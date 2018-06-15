using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    public class SC_GetTaskSheetTypeRt
    {
        [DataMember]
        public string wDepartmentCode { get; set; }
        [DataMember]
        public string wLangCd { get; set; }
    }
}