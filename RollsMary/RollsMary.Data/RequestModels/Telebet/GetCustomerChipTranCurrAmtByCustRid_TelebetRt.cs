using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class GetCustomerChipTranCurrAmtByCustRid_TelebetRt : BaseRt {
		[DataMember]
		public long pCustomerRid { get; set; }
		
	}
}
