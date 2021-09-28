using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {

    [DataContract]
    public class SetCiscoAPIRp {

        [DataMember]
        public SetCiscoAPIData data { get; set; }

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
        public string msgInfo { get; set; }

        [DataMember]
        public string guid { get; set; }
    }

    public class SetCiscoAPIData {
        public string status { get; set; }

        public string message { get; set; }

        public string error { get; set; }
    }
}