using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.IVR {
    [DataContract]
    public class SetProcessIVRActionVerifyRequestRp {
        /// <summary>
        /// 0 = OK
        /// </summary>
        [DataMember]
        public int? ErrCode { get; set; }

        /// <summary>
        /// 返回 OK 或者是 error message
        /// </summary>
        [DataMember]
        public string msg { get; set; }

        [DataMember]
        public List<SetProcessIVRActionVerifyRequestResult> wLst { get; set; }

        [DataMember]
        public List<GetIVRActionVerifyRequestDtlResult> wDtlLst { get; set; }
    }
}