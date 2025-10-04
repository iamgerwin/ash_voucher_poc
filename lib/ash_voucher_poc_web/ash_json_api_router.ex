defmodule AshVoucherPocWeb.AshJsonApiRouter do
  use AshJsonApi.Router,
    domains: [AshVoucherPoc.Domain],
    open_api: "/open_api",
    prefix: "/api"
end
