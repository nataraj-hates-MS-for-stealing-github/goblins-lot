/* Copyright 2010-2011 Ilkka Halila
             2020-2022 Nikolay Shaplov (aka dhyan.nataraj)
This file is part of Goblins' Lot (former Goblin Camp)

Goblin Camp is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Goblin Camp is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License 
along with Goblin Camp. If not, see <http://www.gnu.org/licenses/>.*/
#include "stdafx.hpp"

#include <fstream>
#include <cassert>
#include <vector>
#include <string>
#include <list>

#define BOOST_FILESYSTEM_VERSION 3
#include <boost/foreach.hpp>
#include <boost/filesystem.hpp>
#include <boost/python/detail/wrap_python.hpp>
#include <boost/python.hpp>

namespace py = boost::python;
namespace fs = boost::filesystem;

#include "data/Paths.hpp"
#include "scripting/Engine.hpp"
#include "scripting/API.hpp"
#include "scripting/_gcampapi/LoggerStream.hpp"
#include "Logger.hpp"

namespace Globals {
	py::object loadPackageFunc, printExcFunc;
	Script::API::LoggerStream stream;
}

namespace {
	void LogBootstrapException() {
		py::object excType, excValue, excTB;
		Script::ExtractException(excType, excValue, excTB);
		
		try {
			py::str strExcType  = py::str(excType);
			py::str strExcValue = py::str(excValue);
			
			LOG_FUNC("Python bootstrap error: [" << py::extract<char*>(strExcType) << "] " << py::extract<char*>(strExcValue), "LogBootstrapException");
		} catch (const py::error_already_set&) {
			LOG_FUNC("< INTERNAL ERROR >", "LogBootstrapException");
			PyErr_Print();
		}
	}
}

PyMODINIT_FUNC PyInit_zlib();
PyMODINIT_FUNC PyInit__functools();
PyMODINIT_FUNC PyInit__weakref();
PyMODINIT_FUNC PyInit_time();

namespace Script {
	const short version = 0;

	void Init(std::vector<std::string>& args) {
		LOG("Initialising the engine.");

		PyImport_AppendInittab((char*) "_weakref",  PyInit__weakref);
		PyImport_AppendInittab((char*) "time",      PyInit_time);
		PyImport_AppendInittab((char*) "_funtools", PyInit__functools);
		PyImport_AppendInittab((char*) "zlib",      PyInit_zlib);
		ExposeAPI();

		PyConfig py_config;
		PyConfig_InitPythonConfig(&py_config);

		py_config.isolated = 1; /* isolated mode recommended for embedded solution. See python docs */
		py_config.site_import = 0; /* do not import site modules. (They call local modules "site modules" in python) */

		PyStatus py_status = Py_InitializeFromConfig(&py_config);
		if (PyStatus_Exception(py_status)) throw ("Error initializing python");

		PyConfig_Clear(&py_config);

		wchar_t * w_name;
		size_t w_name_len;
		w_name_len = mbstowcs(NULL, args[0].c_str(), 0);
		w_name = (wchar_t *)malloc((w_name_len + 1) * sizeof(wchar_t));
		if (! w_name) throw("Out of memory"); //FIXME do proper out of memory case
		mbstowcs(w_name, args[0].c_str(), w_name_len + 1);
		Py_SetProgramName(w_name);
		free(w_name);
		LOG("Python " << Py_GetVersion());

		// Prepending Goblins' Lot Python library dir to Python module search path
		{
			fs::path fs_lib_dir = (Paths::Get(Paths::GlobalData) / "lib");
			std::wstring w_lib_dir = fs_lib_dir.wstring(); // Python prefer wide character strings

			LOG("Goblins' Lot Python Library Path = " << fs_lib_dir.string());

			PyObject *pathList = PySys_GetObject("path");
			PyObject *py_lib_dir = PyUnicode_FromWideChar(w_lib_dir.c_str(), w_lib_dir.size());
			if(! py_lib_dir) throw("Problems with creating py_lib_dir object");

			int res = PyList_Insert(pathList, 0, py_lib_dir);
			if (res < 0) throw("Problems with adding py_lib_dir to path list");
			Py_DECREF(py_lib_dir);
		}

		try {
			// Get utility functions.
			LOG("Importing Python modules");
			py::object modImpUtil = py::import("importlib.util");
			py::object modSys = py::import("sys");

			py::object modTB  = py::import("traceback");

			Globals::printExcFunc    = modTB.attr("print_exception");

			LOG("Creating internal namespaces.");
			PyImport_AddModule("__gcmods__");
			PyImport_AddModule("__gcuserconfig__");
			PyImport_AddModule("__gcautoexec__");

			LOG("Setting up console namespace. If you get 'No module named XXXX' error message below, " <<
				"check " << Paths::Get(Paths::GlobalData) / "lib" << " and make sure that module is really there");
			fs::path file_name = Paths::Get(Paths::GlobalData) / "lib" / "__gcdevconsole__.py";
			if (! fs::exists(file_name))
			{
				LOG("ERROR. File not found: " << file_name );
				exit(20);
			}

			py::object spec = modImpUtil.attr("spec_from_file_location")("__gcdevconsole__", file_name.string());
			py::object mod = modImpUtil.attr("module_from_spec")(spec);
			spec.attr("loader").attr("exec_module")(mod);
			modSys.attr("modules")["__gcdevconsole__"] = mod;
			Globals::loadPackageFunc = mod.attr("gcamp").attr("utils").attr("load_package");

			py::exec(
				"log.info('Console ready.')", py::import("__gcdevconsole__").attr("__dict__")
			);
		} catch (const py::error_already_set&) {
			LogBootstrapException();

			LOG("Bootstrap has failed, exiting.");
			exit(20);
		}
	}

	void Shutdown() {
		LOG("Shutting down engine.");

		// Grab Global Interpreter Lock before doing python related stuff
		// Never release it, as it will be gone with Py_Finilize()
		PyGILState_STATE gstate;
		gstate = PyGILState_Ensure();
		
		ReleaseListeners();

		// Unset all global boost::python::objects to prevent crash after
		// finalize
		Globals::printExcFunc    = boost::python::object();
		Globals::loadPackageFunc = boost::python::object();

		Py_Finalize();
	}
	
	void LoadScript(const std::string& mod, const std::string& directory) {
		LOG("Loading '" << directory << "' into '__gcmods__." << mod << "'.");

		PyGILState_STATE gstate;
		gstate = PyGILState_Ensure(); // Grab Global Interpreter Log before doing python stuff

		try {
			Globals::loadPackageFunc("__gcmods__." + mod, directory);
		} catch (const py::error_already_set&) {
			LogException();
		}
		PyGILState_Release(gstate);
	}
	
	void ExtractException(py::object& excType, py::object& excValue, py::object& excTB) {
		PyObject *rawExcType, *rawExcValue, *rawExcTB;
		PyErr_Fetch(&rawExcType, &rawExcValue, &rawExcTB);
		
		excType  = py::object(py::handle<>(rawExcType));
		
		// "The value and traceback object may be NULL even when the type object is not."
		// http://docs.python.org/c-api/exceptions.html#PyErr_Fetch
		
		// So, set them to None initially.
		excValue = py::object();
		excTB    = py::object();
		
		// And convert to py::objects when they're not NULL.
		if (rawExcValue) {
			excValue = py::object(py::handle<>(rawExcValue));
		}
		
		if (rawExcTB) {
			excTB    = py::object(py::handle<>(rawExcTB));
		}
	}
	
	void LogException(bool clear) {
		if (PyErr_Occurred() == NULL) return;
		
		py::object none, excType, excVal, excTB;
		ExtractException(excType, excVal, excTB);
		PyErr_Clear();
		
		Logger::log << "**** Python exception occurred ****\n";
		try {
			Globals::printExcFunc(excType, excVal, excTB, none, boost::ref(Globals::stream));
		} catch (const py::error_already_set&) {
			Logger::log << " < INTERNAL ERROR > \n";
			PyErr_Print();
		}
		Logger::log << Logger::Suffix();
		
		if (!clear) {
			PyErr_Restore(excType.ptr(), excVal.ptr(), excTB.ptr());
		}
	}
}
