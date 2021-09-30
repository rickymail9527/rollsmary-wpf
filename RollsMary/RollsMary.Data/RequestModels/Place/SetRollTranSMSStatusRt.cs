using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Place {
	[DataContract]
	public class SetRollTranSMSStatusRt : BaseRt {
		[DataMember]
		public long? pRollTranRid { get; set; }
		
	}
}
