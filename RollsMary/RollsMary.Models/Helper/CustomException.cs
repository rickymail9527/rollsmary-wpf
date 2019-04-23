using System;

namespace RollsMary.Models {

    public class CustomException : Exception {

        public string errorLog { get; set; }

        public CustomException(string message)
            : base(message) {
        }

        public CustomException(string message, string errorLog)
            : base(message) {
            this.errorLog = errorLog;
        }
    }
}