defmodule AshVoucherPoc.Domain do
  use Ash.Domain,
    extensions: [AshJsonApi.Domain]

  json_api do
    prefix "/api"
    log_errors? true
  end

  resources do
    resource AshVoucherPoc.Accounts.User
    resource AshVoucherPoc.Vouchers.Voucher
    resource AshVoucherPoc.Comments.Comment
  end
end
