using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class RemainTimeM
    {
        public int RemainTime { get; set; }
        public int wMsgNo { get; set; }
        public bool wSuccess { get; set; }
        public string wMsg { get; set; }
        public string wMachineName { get; set; }
    }
}