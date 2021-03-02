using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.TelebetContext {
	public partial class GetCustomerChipTranByRowID_TelebetResult {

		[DataMember]
		public string wRecType { get; set; }

		[DataMember]
		public string wFmCurrCode { get; set; }

		[DataMember]
		public string wToCurrCode { get; set; }

		[DataMember]
		public decimal wExchangeFxRate { get; set; }
	}
}
