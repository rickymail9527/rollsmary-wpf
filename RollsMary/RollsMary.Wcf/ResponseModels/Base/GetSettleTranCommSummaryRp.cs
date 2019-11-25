using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Base {
	[DataContract]
	public class GetSettleTranCommSummaryRp : BaseListRp {

		[DataMember]
		public List<GetSettleTranCommSummaryResult> wLst { get; set; }
	}
}