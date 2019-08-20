using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    /// <summary>
    /// 舊代碼：Wcf.QuerySP.cs-> GetIOUPenalty_Grp  + lo.Entities.OrderBy(q => q.wCompNo).ThenBy(q => q.wRefNo).FirstOrDefault()
    /// </summary>
    [DataContract]
    public class GetIOUPenalty_Grp_AgentTypeRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pIOURid { get; set; }

        [DataMember]
        public long? pPenaltyRID { get; set; }

        [DataMember]
        public string pOutStandOnly { get; set; }

        [DataMember]
        public string pMtype { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}