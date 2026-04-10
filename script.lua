local function newNode(value)
	return { number = value, left = nil, right = nil, height = 1}
end


local function getHeight(node)
	if not node then return 0 end

	return node.height
end


local function getBalance(node)
	if not node then return 0 end

	return getHeight(node.left) - getHeight(node.right)
end


local function updateHeight(node)
	if node then
		node.height = 1 + math.max(getHeight(node.left), getHeight(node.right))
	end
end


local function rotateRight(y)
	print("obrot w prawo wezla " .. y.number)
	local x = y.left
	local temp = x.right

	x.right = y
	y.left = temp

	updateHeight(y)
	updateHeight(x)

	return x
end	


local function rotateLeft(x)
	print("obrot w lewo wezla " .. x.number)
	local y = x.right
	local temp = y.left

	y.left = x
	x.right = temp

	updateHeight(x)
	updateHeight(y)

	return y
end


local function insertBST(node, number)
	if not node then return newNode(number) end

	if number < node.number then
		node.left = insertBST(node.left, number)
	elseif number > node.number then
		node.right = insertBST(node.right, number)
	end

	return node
end


local function insertAVL(node, number)
	if not node then return newNode(number) end

	if number < node.number then
		node.left = insertAVL(node.left, number)
	elseif number > node.number then
		node.right = insertAVL(node.right, number)
	else

		return node
	end

	updateHeight(node)
	local balance = getBalance(node)

	if balance > 1 and number < node.left.number then return rotateRight(node) end
	if balance < -1 and number > node.right.number then return rotateLeft(node) end
	if balance > 1 and number > node.left.number then
		node.left = rotateLeft(node.left)
		return rotateRight(node)
	end
	if balance < -1 and number < node.right.number then
		node.right = rotateRight(node.right)
		return rotateLeft(node)
	end

	return node
end


local function findMinPath(root)
	if not root then print("Drzewo puste") return end

	print("Sciezka: ")
	while root.left do
		print(root.number .. " -> ")
		root = root.left
	end

	print(root.number .. "\n najmniejszy element: " .. root.number)
end


local function findMaxPath(root)
	if not root then print("Drzewo puste") return end

	print("Sciezka: ")
	while root.right do
		print(root.number .. " -> ")
		root = root.right
	end
	print(root.number .. "\n najwiekszy element: " .. root.number)
end


local function searchNode(root, number)
	if not root then return nil end
	print(root.number .. " ")
	if root.number == number then return root end
	print("-> ")
	if number < root.number then return searchNode(root.left, number) end
	return searchNode(root.right, number)
end


local function minValueNode(node)
	local current = node
	while current and current.left do current = current.left end

	return current
end


local function deleteBST(root, number)
	if not root then return root end
	print(root.number .. " -> ")
	
	if number < root.number then
		root.left = deleteBST(root.left, number)
	elseif number > root.number then
		root.right = deleteBST(root.right, number)
	else
		print("Usuwam element: " .. root.number)

		if not root.left then return root.right end
		if not root.right then return root.left end

		local temp = minValueNode(root.right)
		root.number = temp.number
		root.right = deleteBST(root.right, temp.number)
	end

	return root
end

local function deleteAVL(root, number)
	if not root then return root end
	print(root.number .. " -> ")
	
	if number < root.number then
		root.left = deleteAVL(root.left,number)
	elseif number > root.number then
		root.right = deleteAVL(root.right,number)
	else
		print("usuwam element: " .. root.number)
		if not root.left or not root.right then
			local temp = root.left or root.right
			root = temp
		else
			local temp = minValueNode(root.right)
			root.number = temp.number
			root.right = deleteAVL(root.right, temp.number)
		end
	end

	if not root then return root end
	updateHeight(root)
	local balance = getBalance(root)
	if balance > 1 and getBalance(root.left) >= 0 then return rotateRight(root) end
	if balance > 1 and getBalance(root.left) < 0 then
		root.left = rotateLeft(root.left)
		return rotateRight(root)
	end
	if balance < -1 and getBalance(root.right) <= 0 then return rotateLeft(root) end
	if balance < -1 and getBalance(root.right) > 0 then
		root.right = rotateRight(root.right)
		return rotateLeft(root)
	end
	return root
end

local function inOrder(root)
	if root then
		inOrder(root.left)
		print(root.number .. " ")
		inOrder(root.right)
	end
end

local function preOrder(root)
	if root then
		print(root.number .. " ")
		preOrder(root.left)
		preOrder(root.right)
	end
end

local function postOrderDelete(root)
	if root then
		postOrderDelete(root.left)
		postOrderDelete(root.right)
		print("usuwanie ".. root.number)
	end
end


local function printTree(root, space)
	local count = 5
	space = space or 0

	if not root then return end

	space = space + count
	printTree(root.right, space)

	print("\n")
	print(string.rep(" ", space - count) .. root.number)

	printTree(root.left, space)
end

local function createBackbone(tree)
	local dummy = { right = tree.root }
	local parent = dummy
	local current = parent.right
	local count = 0

	while current do
		if current.left then
			local child = current.left
			current.left = child.right
			child.right = current
			parent.right = child
			current = child
		else
			count = count + 1
			parent = current
			current = current.right
		end
	end

	tree.root = dummy.right
	return count
end

local function compress(tree, count)
	local dummy = { right = tree.root }
	local parent = dummy
	local scanner = parent.right

	for i = 1, count do
		if not scanner or not scanner.right then break end
		local child = scanner.right
		scanner.right = child.left
		child.left = scanner
		parent.right = child
		parent = child
		scanner = parent.right
	end
	tree.root = dummy.right
end


local function balanceDSW(tree)
	if not tree.root then return end
	local n = createBackbone(tree)
	local m = (2 ^ math.floor(math.log(n + 1) / math.log(2))) - 1
	compress(tree, n - m)

	while m > 1 do
		m = math.floor(m/2)
		compress(tree,m)
	end
end

local function main()
	local treeBST = {root = nil}
	local rootAVL = nil

	local data = {15, 10, 20 , 8, 12, 17, 25, 30, 5, 11}

	for _,value in ipairs(data) do
		treeBST.root = insertBST(treeBST.root, value)
		rootAVL = insertAVL(rootAVL, value)
	end

	local choice = -1
	while choice ~= 0 do
		print("1. struktura drzew")
		print("2. Min i Max")
		print("3. in-order i pre-order")
		print("4. usun wezel z BST")
		print("5. pre-order poddrzewa")
		print("6. wyrownanie DSW na BST")
		print("7. usun cale drzewa post order")
		print("0. wyjscie")
		print("wybierz opcje: ")
		choice = tonumber(io.read()) or -1

		if choice == 1 then
			print("Drzewo BST")
			printTree(treeBST.root)
			print("Drzewo AVL")
			printTree(rootAVL)
		elseif choice == 2 then
			print("Drzewo BST")
			findMinPath(treeBST.root)
			findMaxPath(treeBST.root)
			print("Drzewo AVL")
			findMinPath(rootAVL)
			findMaxPath(rootAVL)
		elseif choice == 3 then
			print("BST in-order: ")
			inOrder(treeBST.root)
			print("BST pre-order: ")
			preOrder(treeBST.root)
			print("AVL in-order: ")
			inOrder(rootAVL)
			print("AVL pre-order: ")
			preOrder(rootAVL)
		elseif choice == 4 then
			print("ile wezlow usunac: ")
			local n = tonumber(io.read()) or 0
			for i = 1, n do
				print("podaj wartosc klucza: ")
				local value = tonumber(io.read())
				if value then
					treeBST.root = deleteBST(treeBST.root, value)
					rootAVL = deleteAVL(rootAVL, value)
				end
			end	
		elseif choice == 5 then
			print("podaj korzen poddrzewa BST: ")
			local number = tonumber(io.read())
			local subroot = searchNode(treeBST.root, number)
			if subroot then
				print("pre-order poddrzewa: ")
				preOrder(subroot)
			else
				print("nie ma wezla")
			end
		elseif choice == 6 then
			print("przed wyrownaniem pre-order")
			preOrder(treeBST.root)
			balanceDSW(treeBST)
			print("po wyrowanniu pre-order")
			preOrder(treeBST.root)
		elseif choice == 7 then
			print("czyszczenie BST post-order")
			postOrderDelete(treeBST.root)
			treeBST.root = nil
			print("czyszczenie AVL post-order")
			postOrderDelete(rootAVL)
			rootAVL = nil
		end
	end
end

main()
