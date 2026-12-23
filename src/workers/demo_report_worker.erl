-module(demo_report_worker).
-behaviour(shigoto_worker).
-export([perform/1, queue/0, max_attempts/0, global_concurrency/0]).

queue() -> <<"reports">>.
max_attempts() -> 3.
global_concurrency() -> 2.

perform(#{<<"type">> := Type} = _Args) ->
    Total = 1000 + rand:uniform(2000),
    Steps = 10,
    StepSize = Total div Steps,
    lists:foreach(
        fun(I) ->
            timer:sleep(StepSize),
            Progress = min(100, (I * 100) div Steps),
            logger:info(#{msg => <<"Report progress">>, type => Type, progress => Progress})
        end,
        lists:seq(1, Steps)
    ),
    ok;
perform(_) ->
    ok.
