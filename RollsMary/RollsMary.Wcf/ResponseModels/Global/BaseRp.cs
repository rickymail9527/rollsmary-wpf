using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {

    [DataContract]
    public abstract class BaseRp {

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
    }
}