using RollsMary.Data.DataContext.SUNERP.CoreContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Core {
	[DataContract]
	public class GetRemittanceTranExchangeCountRp : BaseRp {

		[DataMember]
		public List<GetRemittanceTranExchangeCountResult> wLst { get; set; }
	}
}