using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetBFExpenseWithCurrCodeRt : BaseRt {
        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pItemGrp { get; set; }

        [DataMember]
        public string pExcludeCurMthEnd_InstSettle { get; set; }

        [DataMember]
        public string pIsSHRMode { get; set; }

       
        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public int pDrinkGrp { get; set; }

    }
}
