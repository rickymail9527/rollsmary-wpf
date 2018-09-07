using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class OP_GetSysTable_ByItemCodeRt : BaseListRt {
		[DataMember]
		public string pItemCode { get; set; }
	}
}
