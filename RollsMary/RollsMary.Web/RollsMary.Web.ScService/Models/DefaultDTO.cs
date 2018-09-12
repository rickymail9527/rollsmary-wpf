using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class DefaultDTO<T>
    {
        public T data { get; set; }
        public bool isSuccess { get; set; }
        public string message { get; set; }
    }
}