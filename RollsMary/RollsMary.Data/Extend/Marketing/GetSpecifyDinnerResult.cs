using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MarketingContext {
	public partial class GetSpecifyDinnerResult {
		private char _RecordState = 'N';


		[DataMember]
		public char RecordState {
			get { return _RecordState; }
			set { _RecordState = value; }
		}
	}
}
