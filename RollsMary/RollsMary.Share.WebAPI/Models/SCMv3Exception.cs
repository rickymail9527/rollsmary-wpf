using RollsMary.Share.WebAPI.Models.Constants;
using System;

namespace RollsMary.Share.WebAPI.Models {
    [Serializable]
    public class SCMv3Exception : System.Exception {
        public int Code;
        public string ErrMessage;
        public string ErrStack;
        //public string RequestModel;

        public object Extra;
        public const int DEFAULT_EXCEPTION_CODE = -1000;

        public SCMv3Exception()
            : base() {
            this.Code = DEFAULT_EXCEPTION_CODE;
        }

        public SCMv3Exception(int? code, string message) : base(message) {
            this.Code = code ?? code.GetValueOrDefault((int)SCMv3ErrorCode.SystemFailed);
            this.ErrMessage = message;
        }

        public SCMv3Exception(SCMv3ErrorCode code, string message) : base(message) {
            this.Code = (int)code;
            this.ErrMessage = message;
        }

        public SCMv3Exception(int? code, string message, object extra) : base(message) {
            this.Code = code ?? code.GetValueOrDefault((int)SCMv3ErrorCode.SystemFailed);
            this.ErrMessage = message;
            this.Extra = extra;
        }

        public SCMv3Exception(SCMv3ErrorCode code, string message, object extra) : base(message) {
            this.Code = (int)code;
            this.ErrMessage = message;
            this.Extra = extra;
        }

        public SCMv3Exception(int? code, string message, Exception innException) : base(message, innException) {
            this.Code = code ?? code.GetValueOrDefault((int)SCMv3ErrorCode.SystemFailed);
            this.ErrMessage = message;
        }

        public SCMv3Exception(SCMv3ErrorCode code, string message, Exception innException) : base(message, innException) {
            this.Code = (int)code;
            this.ErrMessage = message;
        }

        /*
        public SCMv3Exception(SerializationInfo info, StreamingContext context) {
            if (info != null) {
                this.Code = info.GetInt32("errCd");
                this.ErrMessage = info.GetString("errMsg");
                this.ErrStack = info.GetString("errStack");
                //this.RequestModel = info.GetString("requestModel");
            }
        }

        public override void GetObjectData(SerializationInfo info, StreamingContext context) {
            base.GetObjectData(info, context);

            if (info != null)
                info.AddValue("ErrorMessage", this.Message);
        }
        */
    }
}
