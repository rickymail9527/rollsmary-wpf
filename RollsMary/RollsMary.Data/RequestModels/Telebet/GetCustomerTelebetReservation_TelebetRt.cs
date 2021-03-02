using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerTelebetReservation_TelebetRt : BaseListRt {

		[DataMember]
		public int pCompNo { get; set; }

		[DataMember]
		public string pOperateType { get; set; }

		[DataMember]
		public string pLineGrp { get; set; }

		[DataMember]
		public char pShowAll { get; set; }
	}
}
