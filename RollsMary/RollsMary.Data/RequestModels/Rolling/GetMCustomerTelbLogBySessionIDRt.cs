using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Rolling {
	[DataContract]
	public class GetMCustomerTelbLogBySessionIDRt : BaseListRt {

		[DataMember]
		public long pSessionID { get; set; }

		[DataMember]
		public long pRollTranRid { get; set; }
	}
}
