using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class GetTaskSheetTypeLstRt : BaseListRt {
        [DataMember]
        public string pDepartmentCode { get; set; }
        [DataMember]
        public string pParentCode { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
    }
}
