using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_GetCodeDictRt
    {
        [DataMember]
        public string key { get; set; }
        [DataMember]
        public string lang { get; set; }
    }
}