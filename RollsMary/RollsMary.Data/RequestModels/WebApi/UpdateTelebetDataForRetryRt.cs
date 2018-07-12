using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class UpdateTelebetDataForRetryRt : BaseListRt {

		[DataMember]
		public long pTelbLogRid { get; set; }

		[DataMember]
		public long pSessionID { get; set; }

		[DataMember]
		public string pType { get; set; }
	}
}
