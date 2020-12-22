using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {
	[DataContract]
	public class GetFinanceAppsLivePitRequestContentRp : BaseRp {
		[DataMember]
		public List<GetFinanceAppsLivePitRequestContentResult> wLst { get; set; }
    }
}