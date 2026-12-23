-module(shigoto_demo_app).

-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    logger:update_handler_config(
        default,
        formatter,
        {nova_jsonlogger, #{new_line => true}}
    ),
    shigoto_migration:up(default),
    shigoto_demo_sup:start_link().

stop(_State) ->
    ok.
