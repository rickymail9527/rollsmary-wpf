using System;

namespace AcsFabric.Data {

    public class ApiException : Exception {
        private readonly int DEFAULT_CODE = -1;

        public int Code { get; set; }

        public ApiException()
            : base() {
            Code = DEFAULT_CODE;
        }

        public ApiException(string message)
            : base(message) {
            Code = DEFAULT_CODE;
        }

        public ApiException(int code)
            : base("AcsFabic Api exception") {
            Code = code;
        }

        public ApiException(int code, string message)
            : base(message) {
            Code = code;
        }

        public enum ExceptionCode {
            UnknownSystemException = -1,
            ApplicationException = 1,
            ApplicationWarning = 2
        }
    }

    public class InvalidInputException : ApiException {

        public InvalidInputException()
            : base(-1000, "Invalid Input") { }
    }
}