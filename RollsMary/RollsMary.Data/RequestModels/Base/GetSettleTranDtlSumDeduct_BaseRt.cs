using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetSettleTranDtlSumDeduct_BaseRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

		[DataMember]
		public string pAgentCodeIn { get; set; }
		
		[DataMember]
		public string pTryRunMode { get; set; }


	}
}