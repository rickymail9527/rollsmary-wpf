using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetMDAgentTripDtlList_Month_MDDRt : BaseListRt {

        [DataMember]
        public List<GetMDAgentTripList_Month_MDDResult> pLst { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public DateTime? pCurrDate { get; set; }
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

    }
}