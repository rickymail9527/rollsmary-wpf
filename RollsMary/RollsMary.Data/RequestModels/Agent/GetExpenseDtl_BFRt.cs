using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent
{
    [DataContract]
    public class GetExpenseDtl_BFRt : BaseRt
    {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pPointType { get; set; }

        [DataMember]
        public string pItemGrp { get; set; }

        [DataMember]
        public string pExpGroup { get; set; }

        [DataMember]
        public int pDrinkGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }


    }
}
