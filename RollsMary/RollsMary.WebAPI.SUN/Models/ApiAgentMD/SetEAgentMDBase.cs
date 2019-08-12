using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public abstract class SetEAgentMDBase
    {
        public SetEAgentMDRt eAgentMD { get; set; }
    }
}