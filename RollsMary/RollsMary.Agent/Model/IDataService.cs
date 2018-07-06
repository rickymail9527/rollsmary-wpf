using System;

namespace RollsMary.Agent.Model {

    public interface IDataService {

        void GetData(Action<DataItem, Exception> callback);
    }
}