module Errors
  class ServiceError < StandardError; end
  class TimeRangeError < ServiceError; end
  class OverlapError < ServiceError; end
  class LockBusyError < ServiceError; end
  class InvalidParamsError < ServiceError; end
  class NotFoundError < ServiceError; end
end
