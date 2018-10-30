using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class TelebetLiveWinLossInOutRt : BaseListRt {
		[DataMember]
		public long pTranNo { get; set; }

		[DataMember]
		public string pActionType { get; set; }

		[DataMember]
		public string pAgentCodeIn { get; set; }

		[DataMember]
		public string pTelbCustomerID { get; set; }

		[DataMember]
		public string pCurrCode { get; set; }

		[DataMember]
		public decimal pAmount { get; set; }

        [DataMember]
        public decimal pRollingAmt { get; set; }

    }
}
