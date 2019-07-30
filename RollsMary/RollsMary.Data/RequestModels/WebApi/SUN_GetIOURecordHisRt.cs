using System;
using System.Runtime.Serialization;
//8.8   Get IOU Record History (下線管理 –詳細罰息)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetIOURecordHisRt {
        [DataMember]
        public string reference_no { get; set; }
    }    
}
