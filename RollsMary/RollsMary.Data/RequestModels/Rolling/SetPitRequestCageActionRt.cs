using RollsMary.Data.DataContext.Rolling_SUNERPContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetPitRequestCageActionRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pRequestRID { get; set; }

        [DataMember]
        public List<SetPitRequestCageActionResult> pFollowUpTogetherRidXML { get; set; }

        [DataMember]
        public string pResponseRemark { get; set; }

        [DataMember]
        public string pAction { get; set; }

        [DataMember]
        public string pSettleUUID { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public string pTel { get; set; }

        [DataMember]
        public string pRecStatus { get; set; }

        [DataMember]
        public bool IsAccessAgentSummary { get; set; }

        [DataMember]
        public string TranType { get; set; }

        [DataMember]
        public char? IsRemark { get; set; }
    }
}
