using RollsMary.Data.DataContext.PlaceContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Place {
	[DataContract]
	public class GetCustTotalWinLossByRollTranNo_PLACERp : BaseListRp {
		[DataMember]
		public GetCustTotalWinLossByRollTranNo_PLACEResult wData { get; set; }

		[DataMember]
		public List<GetCustTotalWinLossByRollTranNo_PLACEResult> wLst { get; set; }
	}
}