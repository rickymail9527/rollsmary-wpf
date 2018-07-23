using GalaSoft.MvvmLight.Messaging;
using System;
using System.Collections.Generic;

namespace RollsMary.Base.Model {

    public class UpdateRowIDMessage : MessageBase {
        public bool IsLocalChange { get; set; }

        public string Type { get; set; }

        public long RowID { get; set; }
        public List<long> RowIDLst { get; set; }

        public DateTime UpdateTime { get; set; }


    }
}