using RollsMary.Data.DataContext.CoreContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Core {
	[DataContract]
	public class GetCustomerCountTelebetTranRp : BaseRp {

		[DataMember]
		public List<GetCustomerCountTelebetTranResult> wLst { get; set; }
	}
}