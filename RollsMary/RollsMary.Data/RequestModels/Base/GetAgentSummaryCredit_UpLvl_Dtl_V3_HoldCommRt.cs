using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsUpAgent { get; set; }

        /// <summary>
        /// --ALL | SO | IOU | CH | F | Y
        /// </summary>
        [DataMember]
        public string pType { get; set; }

        /// <summary>
        /// --ALL | OD = Overdue | N = Normal | NS = Not Settle | STORE | L = Loan | OD_L = Overdue Loan | N_L = Normal Loan
        /// </summary>
        [DataMember]
        public string pMode { get; set; }

        /// <summary>
        /// A = ALL | I = IOU | Y = Operate + IOU | F = Foreign + IOU
        /// </summary>
        [DataMember]
        public char pCreditType { get; set; }

        /// <summary>
        /// A = ALL | I = IOU | Y = Operate + IOU | F = Foreign + IOU
        /// </summary>
        [DataMember]
        public string pCurrCode { get; set; }
    }
}