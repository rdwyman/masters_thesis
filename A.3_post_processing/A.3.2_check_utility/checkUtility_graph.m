function checkUtility_graph(ax,data,criteria)

if ~isstruct(data)||length(data.rel)==1
	return
end

dumpsteps=criteria.dumpsteps;

axes(ax)
hold on
plot(dumpsteps(1:length(data.rel)),data.rel)
plot(dumpsteps(data.nuc_ind),data.rel(data.nuc_ind),'*')
hold off

end
