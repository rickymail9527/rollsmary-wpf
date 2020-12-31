using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Core {
	[DataContract]
	public class GetRemittanceTranExchangeCountRt : BaseRt {

		[DataMember]
		public int pCompNo { get; set; }

		[DataMember]
		public string pCageCodeIn { get; set; }
	}
}
