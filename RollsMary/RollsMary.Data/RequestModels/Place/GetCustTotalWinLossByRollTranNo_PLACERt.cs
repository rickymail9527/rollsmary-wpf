using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Place {
	[DataContract]
	public class GetCustTotalWinLossByRollTranNo_PLACERt : BaseListRt {
		[DataMember]
		public string pRollTranNo { get; set; }
	}
}
