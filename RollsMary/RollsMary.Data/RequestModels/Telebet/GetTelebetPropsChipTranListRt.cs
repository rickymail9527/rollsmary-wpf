using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetTelebetPropsChipTranListRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public DateTime? pFmDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pECityPlayType { get; set; }

        [DataMember]
        public string pSysStatus { get; set; }

        [DataMember]
        public string pResponseStatus { get; set; }

    }
}
