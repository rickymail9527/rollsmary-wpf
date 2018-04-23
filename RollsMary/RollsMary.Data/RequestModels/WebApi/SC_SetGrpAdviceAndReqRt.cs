using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_SetGrpAdviceAndReqRt : BaseRt {
        [DataMember]
        public long pUpdBy { get; set; }
        [DataMember]
        public List<SC_AdviceAndReqModel> Advice_Req_Data { get; set; }
        [DataMember]
        public List<SC_TaskSheetModel> TaskSheet_Data { get; set; }

    }
}