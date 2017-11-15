using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class LockCustomerTelebetRequestRt : BaseRt {
		[DataMember]
		public int pCompNo { get; set; }

		[DataMember]
		public long pTelebetRid { get; set; }
		
		[DataMember]
		public long? pUpdBy { get; set; }
		
	}
}
