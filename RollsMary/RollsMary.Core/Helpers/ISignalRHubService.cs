namespace RollsMary.Core {

    public interface ISignalRHubService {

        void RegisterListener();

        void UnRegisterListener();

        //Only Trigger when DB Table data changed
        //void ChangeShift(string pCompID, System.DateTime? pCompDate, char? pCompShift);
        //void PlaceChangeShift(string pCompID, System.DateTime? pCompDate);
    }
}