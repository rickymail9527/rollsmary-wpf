using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class SetEAgentMDOtherInfoRt : SetEAgentMDBase
    {
        public SetEAgentMDOtherInfo[] eAgentMDOtherInfoList { get; set; }
    }
}