+++
title = "Changing the Supervisor: from T3 Code to Antigravity"
date = 2026-12-28T10:00:00+01:00
description = "For months T3 Code gave me web and mobile access to agents via ACP. Now Antigravity web/PWA and cloud remove an intermediate layer: a direct Supervisor, an Administrator to wake up, less terminal and more graphical interface."
tags = ["agents", "antigravity", "t3-code", "lab"]
author = "Tazzo"
+++

I have never written about T3 Code in an article, but I have been using it for a couple of months. It is an excellent tool and it works very well. I mainly used it because it let me connect to the lab's internal agent, Antigravity, both from the web and from an app on my phone. It was very convenient.

Behind the scenes, T3 Code manages agents with the ACP protocol and can also start Antigravity, which normally, under the subscription terms of service, cannot be used as an API with an address, as I do with other services. That is why I always used it behind T3 Code, which works very well as an agent hub. I have used it since I stopped using Ambrogio, which did the same job: it used the ACP protocol to orchestrate agents behind the scenes, without violating the terms of service.

The lab Supervisor, TazPod, therefore worked for a while through two layers: T3 Code in front and, underneath, Antigravity. It worked, but it was one extra step between me, the agents' channel and the real agent.

Now Antigravity has come out with agents both in the cloud and remotely controllable. Not everything is out in Italy yet, but the server to set up so it runs behind the scenes can already be done, and I can already access it through the web interface that installs as a PWA on Android very simply. It works well: this way I can use Antigravity as a Supervisor managed via web and also from my phone.

I am also testing Antigravity in its cloud version, which runs on Google's computers. It is an agent external to the lab, because it runs on another machine, and that works well too. The only pity is that after five minutes of chat inactivity the machine shuts down: it is not always present, it has to be woken when needed. That is fine, because it will be the Administrator, the one who intervenes when something goes wrong on the main machine. Since it is not on the same machine, it can intervene when needed: I wake it up and put it to work. It too has been put on the tailnet, is in the group like everyone else and can talk on the shared chat. It just has to be woken up.

The Supervisor change happened on 26 December, inside the same container and under the supervision of the Custodian, Pi Roam. Before the definitive change I ran parallel tests, with a temporary name, and a controlled restart: the single chat remained intact and the new Supervisor resumed answering. At that point the name went back to the usual one, TazPod.

T3 Code has not been deleted. It stays on silently, without answering, until I decide: if something goes wrong, the old road is still there. It is the same criterion used for the lab's other tools: change fast, but the way back must remain possible until the new thing has proven it holds.

The change did leave a concrete gap, though. Antigravity's terminal is sparse, especially from a phone: keys such as arrows and Control are missing, and unlocking the lab keys from there was cumbersome. Instead of keeping the old tool alive for that single function, I had two dedicated interfaces built for the Supervisor, one for unlocking keys and one terminal, with the special-keys bar above the phone keyboard. That same evening I tried them and they worked.

There is also a more general reason. It has been a while since I stopped using tmux or Herdr, and now a new terminal multiplexer called Rex is also coming out. They all do the same job and do it well, but in the age of artificial intelligence a terminal interface is starting to feel a bit small and awkward. I have always been a terminal worker, I worked there for a very long time and always felt at home. Now, however, with the new AI agents, having a graphical interface is sometimes necessary: to see charts, to pass images, to manage communication with many agents better.

The graphical interface, like the one I use on Pi Roam, is much more manageable and works better. It has already been a few months since I stopped working from the terminal except when strictly necessary: I almost always use the web or Android interface, and this lets me work at another level while having the same capabilities as before.

The evolution towards the web interface of Pi Roam and Antigravity, removing the layer in the middle, is a step that lets us work in closer contact: fewer intermediate layers. Even though T3 Code was an excellent tool, it worked very well and, in the right situations, it is a tool I recommend.
