using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class WriteApiLog_CoreRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pApiName { get; set; }

        [DataMember]
        public string pQueryStr { get; set; }

        [DataMember]
        public string pPostData { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pSrc { get; set; }

        [DataMember]
        public string pResponse { get; set; }

        [DataMember]
        public Int64? pReferRID { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public DateTime? pActionDt { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}