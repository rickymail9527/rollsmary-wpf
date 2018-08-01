using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.DataContext.RequestModel
{
    public class SC_GetLookUpByTypeListRt : BaseRt
    {
        [DataMember]
        public List<SC_LookUpByTypeModel> Type_Data { get; set; }
        [DataMember]
        public string wLangCd { get; set; }
    }
}