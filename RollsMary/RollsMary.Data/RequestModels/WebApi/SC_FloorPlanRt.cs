using System.Runtime.Serialization;
// 1.2   Gaming Floor
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SC_FloorPlanRt {
        [DataMember]
        public string ShowType { get; set; }
        [DataMember]
        public int CompNo { get; set; }
        [DataMember]
        public string Type { get; set; }
        [DataMember]
        public int PageSize { get; set; }
        [DataMember]
        public int PageNum { get; set; }

        public SC_FloorPlanRt() {
            this.Type = string.Empty;
            this.PageSize = 20;
            this.PageNum = 1;
        }
    }

}
