using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    public class GetPropsChipTranRt : BaseListRt {
        [DataMember]
        public int pCompno { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public DateTime pDate { get; set; }
        [DataMember]
        public char pShift { get; set; }
        [DataMember]
        public string pChipCode { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public DateTime? pBeginDt { get; set; }
        [DataMember]
        public DateTime? pEndDt { get; set; }
    }
}
