using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.DataContext.RequestModel
{
    [DataContract]
    public class SC_GetAdviceTypeRt
    {
        [DataMember]
        public string wLangCd { get; set; }
    }
}