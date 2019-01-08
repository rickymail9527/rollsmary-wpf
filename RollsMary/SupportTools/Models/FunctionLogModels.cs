using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Web;

namespace RollexSupportTools.Models {
    public class FunctionLogModel {
        public int RowID { get; set; }
        public string UsrID { get; set; }
        public string FnName { get; set; }
        public string DatabaseName { get; set; }
        public string ServerName { get; set; }
        public string ScriptContext { get; set; }
        public string Remark { get; set; }
        public int UpdBy { get; set; }
        public DateTime UpdDt { get; set; }
    }
}