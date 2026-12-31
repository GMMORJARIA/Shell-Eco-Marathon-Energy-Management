"""Warwick Eco Racing | animated demonstration dashboard.
Run: streamlit run app.py
All displayed telemetry is synthetic demonstration data, NOT model output.
"""
import time
import numpy as np
import pandas as pd
import plotly.graph_objects as go
import streamlit as st

st.set_page_config(page_title='WER | Energy Strategy', page_icon='⚡', layout='wide')
PURPLE = '#A78BFA'
CYAN = '#35D6ED'
BG = '#0B1020'
GRID = '#27334A'
WHITE = '#EAF1FF'

st.markdown('''<style>
.stApp {background: #0B1020; color: #EAF1FF;}
.block-container {padding-top: 1.4rem; max-width: 1450px;}
h1,h2,h3 {color:#EAF1FF !important;}
[data-testid="stMetric"] {background:#151D31; border:1px solid #29334B; border-radius:12px; padding:14px;}
[data-testid="stMetricValue"] {color:#35D6ED;}
[data-testid="stSidebar"] {background:#11182A;}
</style>''', unsafe_allow_html=True)

st.markdown('<h1 style="margin-bottom:0">WARWICK <span style="color:#35D6ED">ECO RACING</span></h1>', unsafe_allow_html=True)
st.caption('BATTERY ELECTRIC  /  URBAN CONCEPT  /  ENERGY STRATEGY TELEMETRY  /  DEMONSTRATION DATA')

with st.sidebar:
    st.header('Demo controls')
    strategy = st.selectbox('Driving strategy', ['Pulse & glide', 'Constant speed', 'Optimised preview'])
    duration = st.slider('Run duration (simulated seconds)', 30, 120, 70, 10)
    playback = st.slider('Playback speed', 1, 8, 4)
    start = st.button('▶ Run animated demo', use_container_width=True, type='primary')
    st.info('All telemetry is synthetic and for video demonstration only. No live Simulink connection.')

# Deterministic synthetic profiles; these do not represent validated vehicle physics.
t = np.linspace(0, duration, 151)
if strategy == 'Constant speed':
    speed = 7.2 * (1 - np.exp(-t / 4))
elif strategy == 'Pulse & glide':
    speed = (7.0 + 1.0 * np.sin(2 * np.pi * t / 23)) * (1 - np.exp(-t / 4))
else:
    speed = (7.0 + 0.48 * np.sin(2 * np.pi * t / 32)) * (1 - np.exp(-t / 4))
acc = np.gradient(speed, t)
power = np.clip(220 + 620 * acc + 8.0 * speed**2, -130, 1200)
energy_wh = np.r_[0, np.cumsum((power[1:] + power[:-1]) / 2 * np.diff(t) / 3600)]
distance = np.r_[0, np.cumsum((speed[1:] + speed[:-1]) / 2 * np.diff(t))]
soc = 100 - energy_wh / 750 * 100

metrics = st.empty()
plots = st.empty()
progress_label = st.empty()
progress_bar = st.empty()

def plot_trace(x, y, idx, name, units, color, fill=False):
    fig = go.Figure()
    fig.add_trace(go.Scatter(x=x[:idx+1], y=y[:idx+1], mode='lines', name=name,
                             line=dict(color=color, width=3), fill='tozeroy' if fill else None,
                             fillcolor='rgba(53,214,237,0.10)' if fill else None))
    fig.update_layout(template='plotly_dark', height=255, margin=dict(l=20,r=12,t=38,b=25),
                      paper_bgcolor='#151D31', plot_bgcolor='#151D31',
                      title=dict(text=name, font=dict(size=15, color=WHITE)),
                      font=dict(color=WHITE), showlegend=False,
                      xaxis=dict(title='Time (s)', range=[0, duration], gridcolor=GRID, zeroline=False),
                      yaxis=dict(title=units, gridcolor=GRID, zeroline=False),
                      uirevision='keep')
    return fig

def render(idx):
    with metrics.container():
        a,b,c,d = st.columns(4)
        a.metric('VEHICLE SPEED', f'{speed[idx]:.2f} m/s')
        b.metric('MOTOR / DC POWER', f'{power[idx]:.0f} W')
        c.metric('ENERGY USED', f'{energy_wh[idx]:.2f} Wh')
        d.metric('BATTERY SOC', f'{soc[idx]:.1f} %')
    with plots.container():
        a,b = st.columns(2)
        with a: st.plotly_chart(plot_trace(t,speed,idx,'Vehicle speed','m/s',CYAN,True), use_container_width=True, key=f'speed_{idx}')
        with b: st.plotly_chart(plot_trace(t,power,idx,'Electrical power','W',PURPLE), use_container_width=True, key=f'power_{idx}')
        c,d = st.columns(2)
        with c: st.plotly_chart(plot_trace(t,energy_wh,idx,'Cumulative battery energy','Wh',CYAN), use_container_width=True, key=f'energy_{idx}')
        with d: st.plotly_chart(plot_trace(t,soc,idx,'Battery state of charge','%',PURPLE), use_container_width=True, key=f'soc_{idx}')
    progress_label.markdown(f'**SIMULATED DISTANCE:** {distance[idx]:.0f} m  |  **STRATEGY:** {strategy.upper()}')
    progress_bar.progress(float(idx / (len(t)-1)))

if start:
    for idx in range(0,len(t),playback):
        render(idx)
        time.sleep(0.06)
    render(len(t)-1)
    st.success('Demo complete — synthetic data only.')
else:
    render(0)
    st.caption('Select ▶ Run animated demo to animate the graphs for screen recording.')
