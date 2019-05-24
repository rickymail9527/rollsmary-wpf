

using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {

    [DataContract]
    public class GetGiftLstRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDateFrom { get; set; }

        [DataMember]
        public DateTime? pDateTo { get; set; }

        [DataMember]
        public long? pReqCounterRid { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pDeptCd { get; set; }

        [DataMember]
        public string pReasonCd { get; set; }

        [DataMember]
        public char? pIsReceived { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public int? pPageNum { get; set; }

        [DataMember]
        public int? pPageSize { get; set; }


    }
}

