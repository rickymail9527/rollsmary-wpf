using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetCageAndAgentMDInfo : SUNCRMApiResponseBase
    {
        public long EAgentMDID { get; set; }
        public string CageCodeIn { get; set; }
    }
}