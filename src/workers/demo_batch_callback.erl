-module(demo_batch_callback).
-behaviour(shigoto_worker).
-export([perform/1]).

perform(Args) ->
    Event = maps:get(<<"_batch_event">>, Args, <<"complete">>),
    BatchType = maps:get(<<"batch_type">>, Args, <<"unknown">>),
    logger:notice(#{msg => <<"Batch finished">>, event => Event, batch_type => BatchType}),
    ok.
