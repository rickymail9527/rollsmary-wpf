using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.TelebetContext {
	public partial class GetCustomer_ByRowIDResult {

		[DataMember]
		public string wWebPassword { get; set; }
		
	}
}
