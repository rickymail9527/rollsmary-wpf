using RollsMary.Data.DataContext.RollingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Rolling {

	public class GetCustomerTelebetLog_RollingRp : BaseListRp {
		[DataMember]
		public List<GetCustomerTelebetLog_RollingResult> wLst { get; set; }
	}
}