using RollsMary.Data.DataContext.BaseContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Base {
	[DataContract]
	public class GetFoodDrinkBalSummary_V2Rp : BaseListRp {

		[DataMember]
		public List<GetFoodDrinkBalSummary_V2Result> wLst { get; set; }
	}
}