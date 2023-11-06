using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetRequestIDRemainTimeRt
    {
        [DataMember]
        public string RequestId { get; set; }
    }
}