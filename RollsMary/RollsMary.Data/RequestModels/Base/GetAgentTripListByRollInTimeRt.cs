using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base
{

    [DataContract]
    public class GetAgentTripListByRollInTimeRt : BaseListRt
    {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime pRollInTime { get; set; }
        [DataMember]
        public long pCustWinLossTranRowID { get; set; }
    }
}