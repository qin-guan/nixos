update:
	nix flake update
	git add -A
	git commit -m "chore: update" || true
	git pull --rebase
	git push
	sudo nixos-rebuild switch

update-boot:
	nix flake update
	git add -A
	git commit -m "chore: update" || true
	git pull --rebase
	git push
	sudo nixos-rebuild boot

update-darwin:
	nix flake update
	git add -A
	git commit -m "chore: update" || true
	git pull --rebase
	git push
	sudo darwin-rebuild switch --flake .
