using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {
	[DataContract]
	public class GetCustomerByTelbCustId_WebApiRt : BaseListRt {
		[DataMember]
		public string pCustId { get; set; }
	}
}
