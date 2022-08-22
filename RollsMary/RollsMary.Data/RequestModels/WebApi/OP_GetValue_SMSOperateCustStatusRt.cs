using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
	public class OP_GetValue_SMSOperateCustStatusRt : BaseListRt {
        [DataMember]
        public System.Xml.Linq.XElement pXML { get; set; }
    }
}
