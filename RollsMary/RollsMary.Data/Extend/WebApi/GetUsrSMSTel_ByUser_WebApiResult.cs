using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.WebApiContext {
	public partial class GetUsrSMSTel_ByUser_WebApiResult {
		private string _RecordState = "N";

		[DataMember]
		public string RecordState {
			get { return _RecordState ?? "N"; }
			set { _RecordState = value; }
		}
	}
}
