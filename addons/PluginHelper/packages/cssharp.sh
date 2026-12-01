#! /bin/bash

PluginPackage.cssharp::download () {
	PluginHelper::unpackZip \
		https://github.com/roflmuffin/CounterStrikeSharp/releases/download/v1.0.381/counterstrikesharp-with-runtime-linux-1.0.381.zip \
		3de07c58ebc152dc4121e45c6cd58622566df2146ae6ccf134f6b44aa339782a
}
