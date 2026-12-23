-module(shigoto_demo_router).
-behaviour(nova_router).

-export([routes/1]).

routes(_Environment) ->
    [
        #{
            prefix => ~"/api",
            security => false,
            plugins => [
                {pre_request, nova_request_plugin, #{decode_json_body => true}}
            ],
            routes => [
                {~"/email", fun shigoto_demo_controller:email/1, #{methods => [post]}},
                {~"/report", fun shigoto_demo_controller:report/1, #{methods => [post]}},
                {~"/webhook", fun shigoto_demo_controller:webhook/1, #{methods => [post]}},
                {~"/batch", fun shigoto_demo_controller:batch/1, #{methods => [post]}},
                {~"/stats", fun shigoto_demo_controller:stats/1, #{methods => [get]}}
            ]
        },
        #{
            prefix => ~"",
            security => false,
            routes => [
                {~"/", fun(_) -> {json, #{status => ~"ok", dashboard => ~"/shigoto"}} end, #{
                    methods => [get]
                }}
            ]
        }
    ].
