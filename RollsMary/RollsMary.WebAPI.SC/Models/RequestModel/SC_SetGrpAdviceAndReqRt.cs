using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SC_SetGrpAdviceAndReqRt : BaseRt {

        //R#43680 OP#16335 API:apiSC/v1/SetGrpAdviceAndReq 加入wUpdBy在header部分
        [DataMember]
        public long wUpdBy { get; set; }

        [DataMember]
        public List<SC_AdviceAndReqModel> Advice_Req_Data { get; set; }
        [DataMember]
        public List<SC_TaskSheetModel> TaskSheet_Data { get; set; }
    }
}