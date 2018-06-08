using System;

namespace RollsMary.Operate.Model {
    public interface IDataService {
        void GetData(Action<DataItem, Exception> callback);
    }
}
