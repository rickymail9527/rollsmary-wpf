using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Rolling {

	[DataContract]
	public class GetCustomerTelebetLog_RollingRt : BaseListRt {

		[DataMember]
		public long? pRowID { get; set; }

		[DataMember]
		public string pCustomerID { get; set; }

		[DataMember]
		public string pOperateType { get; set; }

		[DataMember]
		public long? pRollTranID { get; set; }

		[DataMember]
		public long? pSessionID { get; set; }

		[DataMember]
		public string pType { get; set; }

		[DataMember]
		public string pRequestStatus { get; set; }
		
	}
	
}
