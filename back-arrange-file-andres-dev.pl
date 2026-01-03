#!/usr/bin/perl

#This script should be run inside andres6936-dev branch

use strict;
use Path::Tiny;


my $rules =
{
  'Source/Config' => 'src/data',
  'Source/Config/WindowConfig.cpp' => 'src',

  'Source/Eden' => 'src',
  'Source/Entity' => 'src',
  'Source/Geometry' => 'src',
  'Source/Graphics' => 'src',
  'Source/Graphics/Tile' => 'src/tileRenderer',
  'Source/Graphics/Tile/OGL' => 'src/tileRenderer/ogl',
  'Source/Graphics/Tile/SDL' => 'src/tileRenderer/sdl',
  'Source/Log' => 'src',
  'Source/Math' => 'src',
  'Source/Mechanism' => 'src',
  'Source/Platform/linux' => 'src/platform/linux',
  'Source/Platform/osx' => 'src/platform/osx',
  'Source/Platform/unix' => 'src/platform/unix',
  'Source/Platform/windows' => 'src/platform/windows',
  'Source/Screen' => 'src',
  'Source/Scripting' => 'src/scripting',
  'Source/Scripting/API' => 'src/scripting/_gcampapi',
  'Source/Task' => 'src',
  'Source/User/Interface' => 'src/UI',
  'Source/User/Interface/Announce.cpp' => 'src',

  'Source/Util' => 'src',

  'Include/Goblin/Config' => 'include/data',
  'Include/Goblin/Config/WindowConfig.hpp' => 'include',
  'Include/Goblin/Eden' => 'include',
  'Include/Goblin/Entity' => 'include',
  'Include/Goblin/Geometry' => 'include',
  'Include/Goblin/Graphics' => 'include',
  'Include/Goblin/Graphics/Tile' => 'include/tileRenderer',
  'Include/Goblin/Graphics/Tile/OGL' => 'include/tileRenderer/ogl',
  'Include/Goblin/Graphics/Tile/SDL' => 'include/tileRenderer/sdl',
  'Include/Goblin/Log' => 'include',
  'Include/Goblin/Math' => 'include',
  'Include/Goblin/Mechanism' => 'include',
  'Include/Goblin/Screen' => 'include',
  'Include/Goblin/Scripting' => 'include/scripting',
  'Include/Goblin/Scripting/API' => 'include/scripting/_gcampapi',
  'Include/Goblin/Task' => 'include',
  'Include/Goblin/Task/Enum' => 'include/Enum',
  'Include/Goblin/User/Interface' => 'include/UI',
  'Include/Goblin/User/Interface/Announce.hpp' => 'include',
  'Include/Goblin/User/Interface/Abstract' => 'include/UI/Abstract',
  'Include/Goblin/User/Interface/Enum' => 'include/UI/Enum',
  'Include/Goblin/Util' => 'include',
};
my $visited = {};


my $i_src = path("Source")->iterator({recurse =>1});
my $i_include = path("Include")->iterator({recurse =>1});

my $target_path = path("../andres-dev.squased");
$target_path->remove_tree if $target_path->exists;

while ( my $path = $i_src->() || $i_include->() ) {
    next if $path->is_dir;
    next unless $path=~/\.[hc]pp$/;
    print $path," -> ";

    my $parent = $path->parent;

    # if we have specific rule for a file
    if ($rules->{$path})
    {
       $parent = $path;
    } 

    $visited->{$parent} = 1;

    die "No rule for '$parent' dir" unless $rules->{$parent};

    my $res = $target_path->child($rules->{$parent})->child($path->basename);
    $res->parent->mkpath;

    $path->copy($res);

    `todos "$res"`;

    print "$res\n";  

}

foreach my $rule (keys %$rules)
{
  die "Rule '$rule' have not been used" unless $visited->{$rule};
}
