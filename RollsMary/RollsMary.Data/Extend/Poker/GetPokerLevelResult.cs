using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext {

    public partial class GetPokerLevelResult {

        private string __LevelChanged = string.Empty;

        [DataMember]
        public string LevelChanged {
            get {

                if (Rank == LastRank)
                    __LevelChanged = "NoChanged";
                else if (Rank < LastRank) {
                    __LevelChanged = "Up";
                } else if (Rank > LastRank) {
                    __LevelChanged = "Down";
                }

                return __LevelChanged;
            }
            set { __LevelChanged = value; }
        }
    }
}
