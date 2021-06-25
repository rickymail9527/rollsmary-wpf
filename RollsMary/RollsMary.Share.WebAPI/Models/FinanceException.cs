using RollsMary.Share.WebAPI.Models.Constants;
using System;

namespace RollsMary.Share.WebAPI.Models {
    [Serializable]
    public class FinanceException : System.Exception {
        public int Code;
        public string ErrMessage;
        public string ErrStack;
        //public string RequestModel;

        public object Extra;
        public const int DEFAULT_EXCEPTION_CODE = -1000;

        public FinanceException()
            : base() {
            this.Code = DEFAULT_EXCEPTION_CODE;
        }

        public FinanceException(int? code, string message) : base(message) {
            this.Code = code ?? code.GetValueOrDefault((int)FinanceErrorCode.SystemFailed);
            this.ErrMessage = message;
        }

        public FinanceException(FinanceErrorCode code, string message) : base(message) {
            this.Code = (int)code;
            this.ErrMessage = message;
        }

        public FinanceException(int? code, string message, object extra) : base(message) {
            this.Code = code ?? code.GetValueOrDefault((int)FinanceErrorCode.SystemFailed);
            this.ErrMessage = message;
            this.Extra = extra;
        }

        public FinanceException(FinanceErrorCode code, string message, object extra) : base(message) {
            this.Code = (int)code;
            this.ErrMessage = message;
            this.Extra = extra;
        }

        public FinanceException(int? code, string message, Exception innException) : base(message, innException) {
            this.Code = code ?? code.GetValueOrDefault((int)FinanceErrorCode.SystemFailed);
            this.ErrMessage = message;
        }

        public FinanceException(FinanceErrorCode code, string message, Exception innException) : base(message, innException) {
            this.Code = (int)code;
            this.ErrMessage = message;
        }

    }
}
