using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummary_ExpTran_ByExpCategoryRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }


        [DataMember]
        public string pExpCategory { get; set; }

        [DataMember]
        public int? pTopNum { get; set; }



    }
}