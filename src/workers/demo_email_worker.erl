-module(demo_email_worker).
-behaviour(shigoto_worker).
-export([perform/1, queue/0, max_attempts/0]).

queue() -> <<"emails">>.
max_attempts() -> 5.

perform(#{<<"to">> := To}) ->
    timer:sleep(50 + rand:uniform(150)),
    logger:info(#{msg => <<"Email sent">>, to => To}),
    ok;
perform(_) ->
    ok.
