using RollsMary.Data.DataContext.TelebetContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Telebet {
	[DataContract]
	public class SetCustomerChipTranRt : BaseListRt {
		[DataMember]
		public List<GetCustomerChipTranByRowID_TelebetResult> pCustomerChipTranData { get; set; }
	}

}
