using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class PrintoutAlignTypes {
        [DataMember]
        public string key { get; set; }
        [DataMember]
        public long RowId { get; set; }
        [DataMember]
        public int Left { get; set; }
        [DataMember]
        public int Top { get; set; }
        [DataMember]
        public int FontSize { get; set; }

        [DataMember]
        public string wCompGroupID { get; set; }
        [DataMember]
        public int wCompNo { get; set; }
        [DataMember]
        public string wLineGrp { get; set; }
        [DataMember]
        public string wTableName { get; set; }
        [DataMember]
        public string wFieldName { get; set; }
        [DataMember]
        public char? wIsHeader { get; set; }
        [DataMember]
        public int? wWidth { get; set; }
        [DataMember]
        public int? wHeight { get; set; }
        [DataMember]
        public string wConverter { get; set; }
        [DataMember]
        public string wConverterParam { get; set; }
        [DataMember]
        public string wStringFormat { get; set; }
    }
}
