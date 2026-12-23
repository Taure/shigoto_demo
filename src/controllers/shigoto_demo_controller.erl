-module(shigoto_demo_controller).

-export([email/1, report/1, webhook/1, batch/1, stats/1]).

email(#{method := <<"POST">>} = Req) ->
    Body = get_body(Req),
    To = maps:get(<<"to">>, Body, <<"user@example.com">>),
    {ok, Job} = shigoto:insert(#{
        worker => demo_email_worker,
        args => #{<<"to">> => To, <<"subject">> => <<"Hello">>},
        queue => <<"emails">>
    }),
    {json, #{enqueued => true, job_id => job_id(Job)}}.

report(#{method := <<"POST">>} = Req) ->
    Body = get_body(Req),
    ReportType = maps:get(<<"type">>, Body, <<"monthly">>),
    {ok, Job} = shigoto:insert(#{
        worker => demo_report_worker,
        args => #{<<"type">> => ReportType},
        queue => <<"reports">>
    }),
    {json, #{enqueued => true, job_id => job_id(Job)}}.

webhook(#{method := <<"POST">>} = Req) ->
    Body = get_body(Req),
    Url = maps:get(<<"url">>, Body, <<"https://httpbin.org/post">>),
    {ok, Job} = shigoto:insert(#{
        worker => demo_webhook_worker,
        args => #{<<"url">> => Url, <<"payload">> => Body},
        queue => <<"webhooks">>
    }),
    {json, #{enqueued => true, job_id => job_id(Job)}}.

batch(#{method := <<"POST">>} = _Req) ->
    {ok, Batch} = shigoto:new_batch(#{
        callback_worker => demo_batch_callback,
        callback_args => #{<<"batch_type">> => <<"email_blast">>}
    }),
    BatchId = maps:get(id, Batch),
    lists:foreach(
        fun(I) ->
            shigoto:insert(#{
                worker => demo_email_worker,
                args => #{
                    <<"to">> => iolist_to_binary([
                        <<"user">>, integer_to_binary(I), <<"@example.com">>
                    ])
                },
                queue => <<"emails">>,
                batch => BatchId
            })
        end,
        lists:seq(1, 5)
    ),
    {json, #{enqueued => true, batch_id => BatchId, jobs => 5}}.

stats(#{method := <<"GET">>} = _Req) ->
    {ok, Counts} = shigoto_dashboard:job_counts(),
    {json, Counts}.

job_id({conflict, #{id := Id}}) -> Id;
job_id(#{id := Id}) -> Id.

get_body(Req) ->
    case maps:get(json, Req, undefined) of
        undefined -> #{};
        Body -> Body
    end.
