# Warwick Eco Racing — animated demo dashboard

A synthetic-data telemetry dashboard intended for a PFS presentation video. **Not actual simulation output.**

## Install and run

```bash
python -m pip install -r requirements.txt
streamlit run app.py
```

The terminal will provide a local browser URL, typically `http://localhost:8501`.

Choose a driving strategy, then press **Run animated demo**. Record the browser window with your preferred screen recorder. Increase the playback speed slider to speed up the animation.

## Future Simulink integration

Replace the synthetic arrays `speed`, `power`, `energy_wh`, `distance`, and `soc` in `app.py` with data exported from validated MATLAB/Simulink simulations. Confirm units and sign conventions before displaying real energy metrics.
