#!/usr/bin/perl

use strict;
use Path::Tiny;

my $iter = path(".")->iterator({recurse =>1});
while ( my $path = $iter->() ) {
    next if $path->is_dir;
    next unless $path=~/\.[hc]pp$/;
    next if $path =~/^__build/;
    next if $path =~/^vendor/;

    my $text = $path->slurp;

    $text =~ s{(\#include\s+")Goblin/Geometry/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Mechanism/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Serialization.hpp}{\1data/Serialization.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Entity/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Task/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Tooltip.hpp}{\1UI/Tooltip.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Eden/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Util/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Screen/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Menu.hpp}{\1UI/Menu.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/SideBar.hpp}{\1UI/SideBar.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Dialog.hpp}{\1UI/Dialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Frame.hpp}{\1UI/Frame.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/UIList.hpp}{\1UI/UIList.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Grid.hpp}{\1UI/Grid.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/ConstructionDialog.hpp}{\1UI/ConstructionDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/MessageBox.hpp}{\1UI/MessageBox.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Label.hpp}{\1UI/Label.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Button.hpp}{\1UI/Button.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/ScrollPanel.hpp}{\1UI/ScrollPanel.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/StockManagerDialog.hpp}{\1UI/StockManagerDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/JobDialog.hpp}{\1UI/JobDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/DevConsole.hpp}{\1UI/DevConsole.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/SquadsDialog.hpp}{\1UI/SquadsDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/AnnounceDialog.hpp}{\1UI/AnnounceDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/TextBox.hpp}{\1UI/TextBox.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/NPCDialog.hpp}{\1UI/NPCDialog.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Spinner.hpp}{\1UI/Spinner.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/UIContainer.hpp}{\1UI/UIContainer.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/User/Interface/Panel.hpp}{\1UI/Panel.hpp}sg;




    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/TileSetLoader.hpp}{\1tileRenderer/TileSetLoader.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/Sprite.hpp}{\1tileRenderer/Sprite.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/TileSetRenderer.hpp}{\1tileRenderer/TileSetRenderer.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/TileSet.hpp}{\1tileRenderer/TileSet.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/Corner.hpp}{\1tileRenderer/Corner.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/TileSetTexture.hpp}{\1tileRenderer/TileSetTexture.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/NPCSprite.hpp}{\1tileRenderer/NPCSprite.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/ConstructionSprite.hpp}{\1tileRenderer/ConstructionSprite.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/SDL/}{\1tileRenderer/sdl/}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/OGL/}{\1tileRenderer/ogl/}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/Tile/}{\1tileRenderer/}sg;

    $text =~ s{(\#include\s+")Goblin/Graphics/TCODMapRenderer.hpp}{\1TCODMapRenderer.hpp}sg;
    
    $text =~ s{(\#include\s+")Goblin/User/Interface/Announce.hpp}{\1Announce.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Scripting/API.hpp}{\1scripting/API.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Scripting/API}{\1scripting/_gcampapi}sg;
    $text =~ s{(\#include\s+")Goblin/Scripting/}{\1scripting/}sg;
    $text =~ s{(\#include\s+")Goblin/Math/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Log/}{\1}sg;
    $text =~ s{(\#include\s+")Goblin/Graphics/UI.hpp}{\1UI.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Config.hpp}{\1data/Config.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Paths.hpp}{\1data/Paths.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Data.hpp}{\1data/Data.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Mods.hpp}{\1data/Mods.hpp}sg;
    $text =~ s{(\#include\s+")Goblin/Config/Tilesets.hpp}{\1data/Tilesets.hpp}sg;


 # new files from andres
 
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Enum/MenuResult.hpp>}{\1"UI/Enum/MenuResult.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Panel.hpp>}{\1"UI/Panel.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Dialog.hpp>}{\1"UI/Dialog.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/UIContainer.hpp>}{\1"UI/UIContainer.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Abstract/Scrollable.hpp>}{\1"UI/Abstract/Scrollable.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Abstract/Drawable.hpp>}{\1"UI/Abstract/Drawable.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Config/WindowConfig.hpp>}{\1"WindowConfig.hpp"}sg;
    $text =~ s{(\#include\s+)"Goblin/Config/WindowConfig.hpp"}{\1"WindowConfig.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/ScrollPanel.hpp>}{\1"UI/ScrollPanel.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Util/Game.hpp>}{\1"Game.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/DevConsole.hpp>}{\1"UI/DevConsole.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/JobDialog.hpp>}{\1"UI/JobDialog.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Geometry/Coordinate.hpp>}{\1"Coordinate.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Graphics/UI.hpp>}{\1"UI.hpp"}sg;

    $text =~ s{(\#include\s+)<Goblin/Entity/Tile.hpp>}{\1"Tile.hpp"}sg;

    $text =~ s{(\#include\s+)<Goblin/Entity/NPC.hpp>}{\1"NPC.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Eden/NatureObject.hpp>}{\1"NatureObject.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Mechanism/Events.hpp>}{\1"Events.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Task/Job.hpp>}{\1"Job.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Mechanism/Fire.hpp>}{\1"Fire.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Mechanism/Spell.hpp>}{\1"Spell.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Util/GCamp.hpp>}{\1"GCamp.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Util/Statistics.hpp>}{\1"Statistics.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Eden/MapRenderer.hpp>}{\1"MapRenderer.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Config/Serialization.hpp>}{\1"data/Serialization.hpp"}sg;
 
    $text =~ s{(\#include\s+)<Goblin/Screen/StatisticsDisplay.hpp>}{\1"StatisticsDisplay.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Util/Flossy.hpp>}{\1"Flossy.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/Mechanism/Stats.hpp>}{\1"Stats.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Frame.hpp>}{\1"UI/Frame.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Label.hpp>}{\1"UI/Label.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/UIList.hpp>}{\1"UI/UIList.hpp"}sg;
    $text =~ s{(\#include\s+)<Goblin/User/Interface/Button.hpp>}{\1"UI/Button.hpp"}sg;


    # tmp


    $path->spew($text);
    print $path,"\n";
}


