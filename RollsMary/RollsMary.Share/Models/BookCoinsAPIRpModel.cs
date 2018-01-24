using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
	public class ExtendAttr {
		public int tradeId { get; set; }
	}

	public class BookCoinsAPIRpModel {
		public bool status { get; set; }
		public ExtendAttr extendAttr { get; set; }
		public object api_error_arg { get; set; }
		public string message { get; set; }
	}
}
