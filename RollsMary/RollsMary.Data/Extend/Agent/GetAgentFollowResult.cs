using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
	public partial class GetAgentFollowResult {
		private string _wUserLineGrp = "";
		private char _RecordState = 'N';

		[DataMember]
		public string wUserLineGrp {
			get { return _wUserLineGrp ?? ""; }
			set { _wUserLineGrp = value; }
		}

		[DataMember]
		public char RecordState {
			get { return _RecordState; }
			set { _RecordState = value; }
		}
	}
}
