using RollsMary.Data.DataContext.MasterContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetSunpplActionCodeFailLogRt : BaseRt {
        [DataMember]
        public ParamBaseJsonDataModel pBaseJsonData { get; set; }

        [DataMember]
        public ParamJsonDataModel pJsonData { get; set; }
    }
    public class ParamBaseJsonDataModel {
        [DataMember]
        public int TestModel { get; set; }
        [DataMember]
        public string UpdDataSource { get; set; }
        [DataMember]
        public string UpdDataAction { get; set; }
        [DataMember]
        public string SysRemark { get; set; }
        [DataMember]
        public long UpdBy { get; set; }
        [DataMember]
        public string ReturnResultSet { get; set; }

    }
    public class ParamJsonDataModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public DateTime CrtTimestamp { get; set; }
        [DataMember]
        public long UsrRID { get; set; }
        [DataMember]
        public string LockType { get; set; }
        [DataMember]
        public long UpdBy { get; set; }
        [DataMember]
        public string RecordState { get; set; }
    }
}