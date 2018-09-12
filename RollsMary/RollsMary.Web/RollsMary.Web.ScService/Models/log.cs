using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class log
    {
        public int id { get; set; }
        public System.Guid scRequestId { get; set; }
        public string requestId { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string requestUrl { get; set; }
        public string parameter { get; set; }
        public string lastReturn { get; set; }
        public string exceptionMessage { get; set; }
        public int retryCount { get; set; }
        public System.DateTime createDatetime { get; set; }
        public System.DateTime lastCallDatetime { get; set; }
    }
}