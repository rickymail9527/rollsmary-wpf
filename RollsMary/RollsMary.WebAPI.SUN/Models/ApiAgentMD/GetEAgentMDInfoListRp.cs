using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDInfoListRp : SUNCRMApiResponseBase
    {
        public GetEAgentMDInfoRp Result { get; set; }
    }
}