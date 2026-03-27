-module(demo_webhook_worker).
-behaviour(shigoto_worker).
-export([perform/1, queue/0, max_attempts/0, backoff/2]).

queue() -> <<"webhooks">>.
max_attempts() -> 5.

backoff(_Attempt, _Error) -> 10.

perform(#{<<"url">> := Url}) ->
    timer:sleep(100 + rand:uniform(400)),
    case rand:uniform(100) =< 20 of
        true ->
            logger:warning(#{msg => <<"Webhook delivery failed">>, url => Url}),
            {error, {delivery_failed, Url}};
        false ->
            logger:info(#{msg => <<"Webhook delivered">>, url => Url}),
            ok
    end;
perform(_) ->
    ok.
