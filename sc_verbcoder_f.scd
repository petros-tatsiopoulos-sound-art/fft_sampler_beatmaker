///server////////////////
(
s.options.memSize=8192*16;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////interface////////////////
s.options.numOutputBusChannels=2;
//s.options.numInputBusChannels=2;
s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recording settings////////////////
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
);


(
s.waitForBoot{
(
Buffer.freeAll;
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:1);
//~c3=Buffer.read(s,"C:/Users/ptat9/Documents/process.mp3");
);
})
(
Tdef(\s, {

~frames=(512);
//((44100/512)*232)
({
 ~n = 16;
~idx = Array.fill(~n, { |i|
((i / (~n - 1)).linexp(0, 1, 1, 232) - 1).round.asInteger
});
~idx.postln;
}.defer);

(
SynthDef(\sampl, {
arg rate=1, pos=0, trig=1, gain=1, theta=0, m=0, decay=1, s1=10, s2=10, mix=1;
var buffer, sample, sample1, render, spec, count=(~n-1), re=1.neg, rep, x, y, z;
var buffer1, render1, spec1, sig, sig1, n=0, set;
var env, gate, scale, az, el, ambi;

buffer = PlayBuf.ar(1,~c1.bufnum, (BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1);
buffer1 = PlayBuf.ar(1,~c2.bufnum, (BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1);

env=gain*EnvGen.ar(Env.sine(decay), Trig.kr(Impulse.kr(Impulse.kr(trig*rate))), doneAction:0);

sample = LocalBuf(~frames);
sample1 = LocalBuf(~frames);

ambi = exp(Complex(0,1)*theta);
az = 	(ambi.real*pi);
el =(ambi.imag*0.5pi);
n=m;

count.do{
re = (re+1);
rep = (re+1);

render = FFT(sample, in:buffer);
render1 = FFT(sample1, in:buffer1);

spec = render.pvcollect(~frames, { |mag, phase, index|  [mag.fold2(s1), phase.wrap2(s2)] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
spec1 = render1.pvcollect(~frames, { |mag, phase, index|  [mag.fold2(s1), phase.wrap2(s2)] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);

set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
(Complex(sin(el*n),sin(el*n)).rho))/2.sqrt;

x = (cos(az) * cos(el) * set);
y = (sin(az) * cos(el) * set);
z = (sin(el) * set * mix);

sig = FreeVerb.ar(IFFT.ar(spec),mix:(z*mix).clip2(1).abs, room:x.fold2(1).abs);
sig1 = FreeVerb.ar(IFFT.ar(spec1),mix:(z*mix).clip2(1).abs, room:y.fold2(1).abs);

Out.ar(0,LeakDC.ar(sig, env*(z/mix)).clip2(1));
Out.ar(1,LeakDC.ar(sig1, env*(z)).clip2(1));
};

}).add
);

6.wait;
(
~sampl=Synth.new(\sampl).register;
(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);
(MIDIdef.cc(\knob_position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos, value)}, 0));
);

(MIDIdef.cc(\knob0rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate, value)}, 1));

(MIDIdef.cc(\knob1angle, {|val, num, chan|
var value;
value = val.linlin(0, 127, pi.neg, pi);
value.postln;
~sampl.set(\theta, value)}, 2));

(MIDIdef.cc(\knob2triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*4));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig, state)}, 3));

(MIDIdef.cc(\knob3freeze, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.01, 16);
value.postln;
~sampl.set(\decay, value)}, 4));

(MIDIdef.cc(\knob4harm, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, 5).round(1).asInteger;
value.postln;
~sampl.set(\m, value)}, 5));

(MIDIdef.cc(\knob5mag, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.0001, 10);
value.postln;
~sampl.set(\s1, value)}, 6));

(MIDIdef.cc(\knob6phase, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.0001, 10);
value.postln;
~sampl.set(\s2, value)}, 7));

(MIDIdef.cc(\knob6phase, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.0001, 1);
value.postln;
~sampl.set(\mix, value)}, 8));
)
});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s).play;
)

//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);
//////recorder
(
{Out.ar(2,SoundIn.ar(0,mul:4))}.play;
s.record(bus:2, numChannels:1,duration:(60*8));
)
////playback
(
~c1=Buffer.readChannel(s,,channels:0);
~c2=Buffer.readChannel(s,,channels:1);
);
(
{Out.ar(0,PlayBuf.ar(1,~c1.bufnum,BufRateScale.kr(~c1.bufnum),loop:0))}.play;
{Out.ar(1,PlayBuf.ar(1,~c2.bufnum,BufRateScale.kr(~c2.bufnum),loop:0))}.play;
s.record(numChannels:2,duration:(60*8));
///











//////////////////////////spectral freeze reference https://www.youtube.com/watch?v=L5aBpliR2h4&list=LL&index=25
/*(
(
~fftsize = 1024; ~hop = 0.25; ~win = 0;
~f = Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop));
//~b.numChannels;
//~f = { Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop)) } ! 2;
//~f.do(_.plot(minval: 0, maxval: 100));
)

( { var sig, chain, localbuf;
sig = PlayBuf.ar(1, ~b, BufRateScale.kr(~b), doneAction: 2);
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = FFT(localbuf, sig, ~hop, ~win);
chain = PV_RecordBuf(chain,~f, run: 1, hop: 0.25, wintype: ~win); 0;
}.play; )


( x = { var sig, chain, localbuf;
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = PV_PlayBuf(localbuf, ~f, LFSaw.ar(32,add:0.5).round(1), loop: 1);
sig = IFFT(chain, ~win); }.play; )

x.set(\rate, 0);
x.set(\rate, 1);
x.set(\rate, -2);
x.release(2);
)*/

