using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_SetGrpAdviceAndReqRt : BaseRt
    {
        [DataMember]
        public List<SC_AdviceAndReqModel> Advice_Req_Data { get; set; }
        [DataMember]
        public List<SC_TaskSheetModel> TaskSheet_Data { get; set; }
    }
}