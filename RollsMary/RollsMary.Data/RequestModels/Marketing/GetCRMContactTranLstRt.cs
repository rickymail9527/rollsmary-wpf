using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class GetCRMContactTranLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDeptCd { get; set; }

        [DataMember]
        public string pCategoryCd { get; set; }

        [DataMember]
        public string pContactStatus { get; set; }

        [DataMember]
        public DateTime? pFromDateTime { get; set; }

        [DataMember]
        public DateTime? pToDateTime { get; set; }

        [DataMember]
        public string pLangCd { get; set; }


    }

}
