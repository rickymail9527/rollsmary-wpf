using System;

namespace RollsMary.Share.Helper {

    public class RequestException : Exception {

        public string errorLog { get; set; }

        public RequestException(string message)
            : base(message) {
        }

        public RequestException(string message, string errorLog)
            : base(message) {
            this.errorLog = errorLog;
        }
    }
}