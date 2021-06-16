using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCustWinLossRemarkByRollTranNoRt : BaseListRt {
		[DataMember]
		public string pRollTranNo { get; set; }
	}
}