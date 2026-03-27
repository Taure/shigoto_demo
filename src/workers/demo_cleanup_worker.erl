-module(demo_cleanup_worker).
-behaviour(shigoto_worker).
-export([perform/1]).

perform(_Args) ->
    timer:sleep(200),
    logger:info(#{msg => <<"Cleanup completed">>}),
    ok.
