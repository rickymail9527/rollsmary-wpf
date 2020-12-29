using RollsMary.Data.DataContext.PlaceContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetCompWinLossTranDtlRt : BaseListRt {

        [DataMember]
        public List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> pLst { get; set; }

        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public long pCompWLTranRowID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public char pSpecialRole { get; set; }
    }
}